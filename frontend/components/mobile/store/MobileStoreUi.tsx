"use client";
import { Box, HStack } from "@chakra-ui/react";
import React from "react";
import { LuCheck } from "react-icons/lu";

type BoxProps = React.ComponentProps<typeof Box>;

/** Selectable pill (M03 brand / year / origin chips): black + check when active. */
export const Chip = ({ active, children, ...rest }: BoxProps & { active?: boolean }) => (
  <Box
    as="button"
    {...{ type: "button", "aria-pressed": !!active }}
    h="44px"
    px="16px"
    rounded="full"
    border="1px solid"
    borderColor={active ? "#0E0E0E" : "#E7E7EA"}
    bg={active ? "#0E0E0E" : "white"}
    color={active ? "white" : "#18181B"}
    fontSize="13px"
    fontWeight="700"
    display="inline-flex"
    alignItems="center"
    gap="6px"
    whiteSpace="nowrap"
    flexShrink={0}
    {...rest}
  >
    {active && <LuCheck size={16} color="#FDB604" strokeWidth={3} />}
    {children}
  </Box>
);

/** Segmented control (M02 type tabs, M03 size/vehicle switch): yellow pill on the active option. */
export const Segmented = <T extends string>({
  options,
  value,
  onChange,
  ...rest
}: Omit<React.ComponentProps<typeof HStack>, "onChange"> & {
  options: { value: T; label: string }[];
  value: T;
  onChange: (v: T) => void;
}) => (
  <HStack role="tablist" gap="4px" p="4px" rounded="14px" bg="#F5F5F6" {...rest}>
    {options.map((o) => (
      <Box
        key={o.value}
        as="button"
        {...{ type: "button", role: "tab", "aria-selected": o.value === value }}
        onClick={() => onChange(o.value)}
        flex="1"
        h="40px"
        rounded="12px"
        bg={o.value === value ? "primary" : "transparent"}
        color={o.value === value ? "#0E0E0E" : "#71717A"}
        fontSize="14px"
        fontWeight={o.value === value ? "800" : "700"}
        transition="background .2s"
      >
        {o.label}
      </Box>
    ))}
  </HStack>
);
