import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { randomBytes } from 'crypto';
import { readFileSync } from 'fs';
import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { FsCollection } from './firestore/coleccion';
import { AdminDriver, FsDriver } from './firestore/driver';
import type { Doc } from './firestore/filtros';

/**
 * Firestore con la forma de uso de MongoDB (demo en GCP con las bases antiguas).
 * Colecciones: Chat_nr, Hilo_chat, Contexto_chat, Perfil_usuario (como siempre),
 * nivel_usuario → Perfil_usuario/{uid}/nivel_usuario/{tema}, y las niv_* de la nivelación.
 */
@Injectable()
export class FirestoreService implements OnModuleInit {
  private readonly logger = new Logger(FirestoreService.name);
  private driver?: FsDriver;

  constructor(private readonly cfg: ConfigService) {}

  onModuleInit() {
    if (this.driver) return;
    const ruta = this.cfg.get<string>('FIREBASE_CREDENTIALS_PATH');
    if (!ruta) throw new Error('Falta FIREBASE_CREDENTIALS_PATH (JSON de la cuenta de servicio de Firebase).');
    const app = getApps()[0] ?? initializeApp({ credential: cert(JSON.parse(readFileSync(ruta, 'utf-8'))) });
    const db = getFirestore(app);
    db.settings({ ignoreUndefinedProperties: true });
    this.driver = new AdminDriver(db);
    this.logger.log('Firestore conectado');
  }

  /** Para pruebas: usar otro driver (por ejemplo, MemoryDriver). */
  usarDriver(d: FsDriver) { this.driver = d; }

  col<T = Doc>(name: string): FsCollection<T> {
    if (!this.driver) throw new Error('Firestore no está inicializado.');
    return new FsCollection<T>(this.driver, name, () => this.newId());
  }

  /** Id nuevo (hex de 24 caracteres, como los de MongoDB). */
  newId(): string {
    return randomBytes(12).toString('hex');
  }
}
