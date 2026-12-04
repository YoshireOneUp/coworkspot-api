import { Entity, PrimaryGeneratedColumn, Column } from "typeorm";

@Entity({ name: "DIRECCIONES" })
export class Direccion {
  @PrimaryGeneratedColumn("identity", { name: "ID_DIRECCION" })
  idDireccion!: number;

  @Column({ name: "TIPO_VIALIDAD", type: "varchar2", length: 15 })
  tipoVialidad!: string;

  @Column({ name: "CALLE", type: "varchar2", length: 100 })
  calle!: string;

  @Column({ name: "NUMERO_EXTERIOR", type: "varchar2", length: 10 })
  numeroExterior!: string;

  @Column({ name: "NUMERO_INTERIOR", type: "varchar2", length: 10, nullable: true })
  numeroInterior!: string | null;

  @Column({ name: "COLONIA", type: "varchar2", length: 80 })
  colonia!: string;

  @Column({ name: "CODIGO_POSTAL", type: "char", length: 5 })
  codigoPostal!: string;

  @Column({ name: "MUNICIPIO", type: "varchar2", length: 80 })
  municipio!: string;

  @Column({ name: "ESTADO_REPUBLICA", type: "varchar2", length: 50 })
  estadoRepublica!: string;

  @Column({ name: "PAIS", type: "varchar2", length: 50 })
  pais!: string;
}