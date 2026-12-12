using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Kito.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddPickupCodeCancel : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_PickupCodes_Collectors_CollectorId",
                table: "PickupCodes");

            migrationBuilder.AlterColumn<Guid>(
                name: "CollectorId",
                table: "PickupCodes",
                type: "uuid",
                nullable: true,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "CancelledAt",
                table: "PickupCodes",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "CreatedByUserId",
                table: "PickupCodes",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

            migrationBuilder.AddForeignKey(
                name: "FK_PickupCodes_Collectors_CollectorId",
                table: "PickupCodes",
                column: "CollectorId",
                principalTable: "Collectors",
                principalColumn: "Id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_PickupCodes_Collectors_CollectorId",
                table: "PickupCodes");

            migrationBuilder.DropColumn(
                name: "CancelledAt",
                table: "PickupCodes");

            migrationBuilder.DropColumn(
                name: "CreatedByUserId",
                table: "PickupCodes");

            migrationBuilder.AlterColumn<Guid>(
                name: "CollectorId",
                table: "PickupCodes",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"),
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldNullable: true);

            migrationBuilder.AddForeignKey(
                name: "FK_PickupCodes_Collectors_CollectorId",
                table: "PickupCodes",
                column: "CollectorId",
                principalTable: "Collectors",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }
    }
}
