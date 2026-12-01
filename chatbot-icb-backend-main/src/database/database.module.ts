import { Global, Module } from '@nestjs/common';
import { PostgresService } from './postgres.service';
import { FirestoreService } from './firestore.service';

@Global()
@Module({
  providers: [PostgresService, FirestoreService],
  exports: [PostgresService, FirestoreService],
})
export class DatabaseModule {}
