using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Kito.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddCollectorRemovalAndNoDuplicates : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Collectors_ParentUserId",
                table: "Collectors");

            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "RemovedAt",
                table: "Collectors",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Collectors_ParentUserId_CollectorUserId",
                table: "Collectors",
                columns: new[] { "ParentUserId", "CollectorUserId" },
                unique: true,
                filter: "\"RemovedAt\" IS NULL");

            migrationBuilder.CreateIndex(
                name: "IX_Collectors_ParentUserId_Email",
                table: "Collectors",
                columns: new[] { "ParentUserId", "Email" },
                unique: true,
                filter: "\"RemovedAt\" IS NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Collectors_ParentUserId_CollectorUserId",
                table: "Collectors");

            migrationBuilder.DropIndex(
                name: "IX_Collectors_ParentUserId_Email",
                table: "Collectors");

            migrationBuilder.DropColumn(
                name: "RemovedAt",
                table: "Collectors");

            migrationBuilder.CreateIndex(
                name: "IX_Collectors_ParentUserId",
                table: "Collectors",
                column: "ParentUserId");
        }
    }
}
