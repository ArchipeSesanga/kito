using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Kito.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddPickupCodeWindow : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "ExpiresAt",
                table: "PickupCodes",
                newName: "ValidUntil");

            migrationBuilder.AddColumn<Guid>(
                name: "CentreId",
                table: "PickupCodes",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

            migrationBuilder.AddColumn<string>(
                name: "CollectorName",
                table: "PickupCodes",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "ValidFrom",
                table: "PickupCodes",
                type: "timestamp with time zone",
                nullable: false,
                defaultValue: new DateTimeOffset(new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified), new TimeSpan(0, 0, 0, 0, 0)));

            migrationBuilder.CreateIndex(
                name: "IX_PickupCodes_CentreId",
                table: "PickupCodes",
                column: "CentreId");

            migrationBuilder.AddForeignKey(
                name: "FK_PickupCodes_Centres_CentreId",
                table: "PickupCodes",
                column: "CentreId",
                principalTable: "Centres",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_PickupCodes_Centres_CentreId",
                table: "PickupCodes");

            migrationBuilder.DropIndex(
                name: "IX_PickupCodes_CentreId",
                table: "PickupCodes");

            migrationBuilder.DropColumn(
                name: "CentreId",
                table: "PickupCodes");

            migrationBuilder.DropColumn(
                name: "CollectorName",
                table: "PickupCodes");

            migrationBuilder.DropColumn(
                name: "ValidFrom",
                table: "PickupCodes");

            migrationBuilder.RenameColumn(
                name: "ValidUntil",
                table: "PickupCodes",
                newName: "ExpiresAt");
        }
    }
}
