import "reflect-metadata";
import { DataSource } from "typeorm";
import path from "path";
import { Usuario } from "@/entities/Usuario.entity";
import { TipoUsuario } from "@/entities/TipoUsuario.entity";
import { Sede } from "@/entities/Sede.entity";
import { Direccion } from "@/entities/Direccion.entity";
import { Espacio } from "@/entities/Espacio.entity";
import { TipoEspacio } from "@/entities/TipoEspacio.entity";
import { Membresia } from "@/entities/Membresia.entity";
import { Suscripcion } from "@/entities/Suscripcion.entity";
import { Reservacion } from "@/entities/Reservacion.entity";
import { EstadoReservacion } from "@/entities/EstadoReservacion.entity";

const walletPath = path.resolve(
  process.cwd(),
  process.env.TNS_ADMIN || process.env.DB_WALLET_LOCATION || "./wallet"
);

const globalForOracle = globalThis as unknown as {
  oracleDataSource?: DataSource;
};

export const AppDataSource =
  globalForOracle.oracleDataSource ??
  new DataSource({
    type: "oracle",
    username: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    connectString: process.env.DB_CONNECT_STRING,
    entities: [
      Usuario,
      TipoUsuario,
      Sede,
      Direccion,
      Espacio,
      TipoEspacio,
      Membresia,
      Suscripcion,
      Reservacion,
      EstadoReservacion,
    ],
    synchronize: false,
    logging: false,
    extra: {
      configDir: walletPath,
      walletLocation: walletPath,
      walletPassword: process.env.DB_WALLET_PASSWORD || undefined,
    },
  });

if (process.env.NODE_ENV !== "production") {
  globalForOracle.oracleDataSource = AppDataSource;
}

export async function connectDB(): Promise<DataSource> {
  if (!AppDataSource.isInitialized) {
    await AppDataSource.initialize();
  }
  return AppDataSource;
}