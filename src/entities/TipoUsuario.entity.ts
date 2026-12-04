import { Entity, PrimaryGeneratedColumn, Column } from "typeorm";

@Entity({ name: "TIPOS_USUARIO" })
export class TipoUsuario {
  @PrimaryGeneratedColumn("identity", { name: "ID_TIPO_USUARIO" })
  idTipoUsuario!: number;

  @Column({ name: "NOMBRE", type: "varchar2", length: 20 })
  nombre!: string;

  @Column({ name: "DESCRIPCION", type: "varchar2", length: 150, nullable: true })
  descripcion!: string | null;
}